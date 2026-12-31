extends "res://tests/harness/suite.gd"
## The fixed Phase 03 course holds every element that the task `03-segment-templates` names
## (docs/plans/PHASE_03.md section 4.6; 03 "Example route graph"; docs/TRACK_SEGMENT_GUIDE.md
## section 8): a main route of 45 to 75 s at 12 m/s; the fork of U06 through a technical
## connector on to the elevated branch of three lanes, with its preview; two rails and one
## transfer (R03) behind the rail entry (R02); the marked drop of R04 with its landing surface,
## and the merge; the risky shortcut of two lanes of F01 with its rejoin; the curve of U05 as
## presentation data; a gate on every active route at every stage boundary, one of them inside the
## elevated branch; recovery anchors on every route; the standing hazard whose hit is a major one
## and puts the racer sideways (KI-050); and skill opportunities with stable ids.
##
## The course is the assembly of the data files (tests/track_generation/segment_kit.gd). Three
## tests step a race on it: the crash into the standing hazard, the marked drop with its trick and
## its perfect landing, and a run through the elevated branch from the fork to the merge.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := Segments.Table
const Kit := Segments.Kit
const Launch := preload("res://tests/flow/launch_kit.gd")

const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const TOLERANCE: float = 0.000001
## The ids of the course that the tests name (`TrackAssembler.course_id_of`).
const TRANSITION: int = 3871
const RAIL_ENTRY: int = 4801
const RAIL_FIRST: int = 5801
const RAIL_SECOND: int = 5802
const TRANSFER: int = 5851
const DROP_GROUP: int = 6900
const DROP_TRICK: int = 6901
const DROP_LANDING: int = 6902
## 01 "Perfect actions": the base FLOW of an aerial trick and of a perfect landing.
const TRICK_AND_LANDING_FLOW: int = 25


func course() -> RaceCourse:
	return Segments.course().course


func placement(id: StringName) -> SegmentPlacement:
	return Segments.course().placement_of(id)


func test_the_main_route_takes_45_to_75_seconds_at_the_base_speed() -> void:
	var movement: MovementConfig = Kit.load_movement()
	check_eq(movement.base_speed_mps, 12.0, "the base speed of the tunables")
	var seconds: float = course().finish_s / movement.base_speed_mps
	check(seconds >= 45.0 and seconds <= 75.0, "the main route to the finish gate: %s s" % seconds)
	check_near(seconds, 680.0 / 12.0, TOLERANCE, "680 m at 12 m/s")
	check(course().route_length_m >= 600.0 and course().route_length_m <= 900.0,
			"03: 600 to 900 m baseline; the surface is %s m long" % course().route_length_m)
	check(course().time_limit_seconds > seconds, "the time limit of the race lies beyond it")
	# The eight templates in the district order of 03, each once.
	var ids: Array[StringName] = []
	var districts: Array[StringName] = []
	var traversal: float = 0.0
	for entry: SegmentPlacement in Segments.course().placements:
		var definition: TrackSegmentDefinition = Segments.registry().find(entry.segment_id)
		ids.append(entry.segment_id)
		districts.append(definition.district)
		traversal += definition.traversal_seconds
	check_eq(ids, [&"S01", &"U05", &"U06", &"R02", &"R03", &"R04", &"F01", &"F02"]
			as Array[StringName], "the segments of the course")
	check_eq(districts, [&"station", &"railway", &"railway", &"rooftop", &"rooftop", &"rooftop",
			&"finale", &"finale"] as Array[StringName], "their districts, in the order of 03")
	check_near(traversal, course().route_length_m / movement.base_speed_mps, TOLERANCE,
			"the traversal times of the templates are the time of the main route")
	check_eq(course().stage_count(), 4, "stages: three checkpoints and the finish gate")
	check_eq(course().build_proxies().size(), 48, "proxies of the course")


func test_the_fork_of_u06_leads_through_a_technical_connector_on_to_the_elevated_branch() -> void:
	var fork: RouteConnector = course().connectors[0]
	check(fork.kind == RouteConnector.Kind.FORK and fork.technical,
			"connector 0 is a fork and a technical connector")
	check_eq([fork.from_route, fork.from_s, fork.to_route, fork.to_s], [0, 190.0, 1, 0.0],
			"it leaves the main route 40 m into U06, on to the start of route 1")
	check_eq(placement(&"U06").course_s(0, 40.0), fork.from_s, "the fork of U06 in the course")
	check_eq([fork.from_lanes, fork.to_lanes], [PackedInt32Array([2, 3, 4]),
			PackedInt32Array([0, 1, 2])], "the lanes 2 to 4 become the three lanes of the branch")
	check_eq(fork.transition_id, TRANSITION, "the id of its perfect route transition")
	check_eq(fork.transition_problems(), PackedStringArray(), "the transition can be judged")
	# The baseline alternative of the technical connector: the lanes 0 and 1 stay on the main
	# route, and a racer that crosses the fork on the ground is moved as well.
	check(not fork.from_lanes.has(0) and not fork.from_lanes.has(1),
			"the lanes 0 and 1 are the baseline alternative: they stay on the main route")
	# The branch: three lanes, elevated beside the main route from its ramp to the merge. It runs
	# straight on where the main route swings away from it (U06) and back on to it (R04), so its
	# first and its last piece are shorter than the main route beside them.
	var graph: RouteGraph = RouteGraph.new(course())
	var forward: float = Table.swing_forward_m()
	var length: float = graph.length(1)
	check_eq(course().lane_count_on(1), 3, "lanes of the elevated branch")
	check_near(length, 14.0 + 90.0 + 90.0 + 18.0 + 2.0 * forward, TOLERANCE,
			"its length: U06 behind the fork, R02, R03 and R04 up to the merge, two swings")
	check_eq([graph.elevation(1, 0.0), graph.elevation(0, fork.from_s)], [0.0, 0.0],
			"it leaves the main route level")
	# It stays on the level of the main route while the two share ground (the 26 m of the swing
	# travel `forward` metres), and climbs beside it.
	check(forward < 26.0, "the swing of the main route ends %s m behind the fork" % forward)
	for s: float in [12.0, forward, 26.0]:
		check_eq(graph.elevation(1, s), 0.0, "the branch is level at %s m" % s)
	check_near(graph.elevation(1, 32.0), 0.5 * Table.DECK_M, TOLERANCE, "half way up its ramp")
	for s: float in [38.0, 120.0, 173.0, 210.0, length]:
		check_eq(graph.elevation(1, s), Table.DECK_M, "the deck of the branch at %s m" % s)
	for s: float in [230.0, 320.0, 410.0]:
		check_eq(graph.elevation(0, s), 0.0, "the main route beside it at %s m" % s)
	check_eq([graph.mapped_progress(1, 0.0), graph.mapped_progress(1, length)], [190.0, 454.0],
			"the progress of its two ends on the main route")
	# Beside, not above: at the exit of U06 lane 0 of the branch is lane 5 of the lane grid, one
	# lane to the right of lane 4 of the main route, 3.2 m higher.
	var exit_s: float = placement(&"R02").start_s[1]
	var beside: Vector3 = (course().to_world(1, exit_s, course().lane_center_on(1, 0), 0.0)
			- course().to_world(0, 230.0, course().lane_center_on(0, 4), 0.0))
	check_near(beside.x, course().lane_width_m, 0.001, "lane 0 of the branch beside lane 4")
	check_near(beside.y, Table.DECK_M, 0.001, "on the deck")
	check_near(beside.z, 0.0, 0.001, "on the entrance line of R02")
	# The preview of the fork: the marker 32 m before it.
	var preview: BranchPreview = Segments.course().previews[0]
	check_eq([preview.connector, preview.marker_s], [0, 158.0], "the preview of the fork")
	check(preview.marker_s > placement(&"U06").start_s[0], "the marker stands inside U06")
	# No hazard and no anchor stands on the fork, and the first hazard of the branch lies a
	# second at the cap behind it.
	var first_row: float = course().routes[0].row_s[0]
	check(first_row >= 18.0, "the first row of the branch lies %s m behind the fork" % first_row)


func test_the_elevated_branch_holds_the_rail_entry_two_rails_and_one_transfer() -> void:
	var rails: Array[GrindRail] = course().rails
	if not check_eq(rails.size(), 3, "rails of the course"):
		return
	for rail: GrindRail in rails:
		check_eq(rail.route_id, 1, "the rail %d lies on the elevated branch" % rail.id)
		check_eq(rail.height_at(rail.entry_s), Table.RAIL_HEIGHT_M, "the rail %d runs 0.8 m up"
				% rail.id)
		check_eq(rail.problems(3, course().routes[0].length_m), PackedStringArray(),
				"problems of the rail %d" % rail.id)
	# R02: the rail entry, a rail over the middle lane with a lane beside it on each side.
	var entry: GrindRail = course().rail_of(RAIL_ENTRY)
	var entry_start: float = placement(&"R02").start_s[1]
	check_near(entry_start, 14.0 + Table.swing_forward_m(), TOLERANCE,
			"where the elevated piece of R02 starts on route 1: behind the piece of U06")
	check_eq([entry.lane, entry.start_s, entry.end_s, entry.entry_s],
			[1, entry_start + 20.0, entry_start + 70.0, entry_start + 22.0], "the rail of R02")
	# R03: two rails in adjacent lanes and the one transfer between them (01 "Begin with two
	# rails and one transition").
	var first: GrindRail = course().rail_of(RAIL_FIRST)
	var second: GrindRail = course().rail_of(RAIL_SECOND)
	var transfer_start: float = placement(&"R03").start_s[1]
	check_eq(transfer_start, entry_start + 90.0,
			"where the elevated piece of R03 starts on route 1: behind the 90 m of R02")
	check_eq([first.lane, first.start_s, first.end_s], [0, transfer_start + 12.0,
			transfer_start + 52.0], "the first rail of R03")
	check_eq([second.lane, second.start_s, second.end_s], [1, transfer_start + 30.0,
			transfer_start + 80.0], "the second rail of R03")
	check_eq(course().rail_transfers.size(), 1, "rail transfers of the course: the one of R03")
	var transfer: RailTransfer = course().rail_transfers[0]
	check_eq([transfer.id, transfer.from_rail_id, transfer.to_rail_id, transfer.at_s],
			[TRANSFER, RAIL_FIRST, RAIL_SECOND, transfer_start + 36.0], "the transfer")
	check_eq(transfer.problems(first, second), PackedStringArray(), "problems of the transfer")
	check(transfer.at_s > second.start_s and transfer.at_s < first.end_s,
			"its window opens where both rails run")
	# The rails cross the gate of the branch: a gate crossed while grinding (plan C3).
	var gate: float = RouteGraph.new(course()).gate_on(1, 1)
	check(first.start_s < gate and gate < first.end_s and second.start_s < gate
			and gate < second.end_s, "the gate of the branch at %s m lies under both rails" % gate)
	# No hazard stands in the lane of a rail along it: a rail never forces a hit.
	for proxy: CollisionProxy in course().build_proxies():
		if proxy.route_id != 1 or proxy.is_gap():
			continue
		for rail: GrindRail in rails:
			var center: float = course().lane_center_on(1, rail.lane)
			var beside: bool = (proxy.lateral_max <= center - 1.0
					or proxy.lateral_min >= center + 1.0)
			check(beside or proxy.s_max < rail.start_s or proxy.s_min > rail.end_s,
					"the proxy %d keeps out of the lane of the rail %d" % [proxy.id, rail.id])
	check_not_null(course().build_rail_field(), "the movement gets a rail field")


func test_the_marked_drop_of_r04_has_its_landing_surface_behind_the_merge() -> void:
	var start: float = placement(&"R04").start_s[0]
	check_eq(start, 410.0, "where R04 starts on the main route")
	# The merge: the elevated branch joins the main route level, on the terrace of R04.
	var merge: RouteConnector = course().connectors[1]
	check(merge.kind == RouteConnector.Kind.MERGE and not merge.technical, "connector 1 is a merge")
	check_eq([merge.from_route, merge.from_s, merge.to_route, merge.to_s],
			[1, course().routes[0].length_m, 0, start + 44.0],
			"the end of the branch joins the main route 44 m into R04")
	check_eq([merge.from_lanes, merge.to_lanes], [PackedInt32Array([0, 1, 2]),
			PackedInt32Array([2, 3, 4])], "its three lanes go on in the lanes 2 to 4")
	var graph: RouteGraph = RouteGraph.new(course())
	check_eq([graph.elevation(1, merge.from_s), graph.elevation(0, merge.to_s)],
			[Table.DECK_M, Table.DECK_M], "both surfaces lie on the terrace, 3.2 m up")
	# The main route climbs beside the branch (4 to 16 m) and swings on to it on the level of
	# the terrace (18 to 44 m): the two share ground on one level only.
	check_eq([graph.elevation(0, start + 4.0), graph.elevation(0, start + 16.0),
			graph.elevation(0, start + 18.0)], [0.0, Table.DECK_M, Table.DECK_M],
			"the main route climbs to the terrace before it swings on to the branch")
	check_near(graph.elevation(0, start + 10.0), 0.5 * Table.DECK_M, TOLERANCE,
			"half way up its ramp")
	# The marked drop: a deck in the lanes 1 to 3 that ends 3.2 m above the surface.
	var launches: Array[LaunchOpportunity] = course().opportunity_set.launches
	if not check_eq(launches.size(), 1, "marked launches of the course: the drop of R04"):
		return
	var drop: LaunchOpportunity = launches[0]
	var ramp: LaunchRamp = drop.ramp
	check_eq([drop.group_id, drop.trick_id(), drop.landing_id],
			[DROP_GROUP, DROP_TRICK, DROP_LANDING], "the ids of the drop: group, trick, landing")
	check_eq([ramp.route_id, ramp.lanes], [0, PackedInt32Array([1, 2, 3])], "its route and lanes")
	check_eq([ramp.start_s, ramp.lip_s], [start + 68.0, start + 84.0], "the deck of the drop")
	check(ramp.start_s > merge.to_s, "the drop lies behind the merge: back on the main route")
	check_eq(ramp.lip_height_m, Table.DECK_M, "the lip lies 3.2 m above the surface below it")
	check_eq([graph.elevation(0, ramp.start_s), graph.elevation(0, ramp.lip_s)],
			[Table.DECK_M, 0.0], "the surface falls by the same 3.2 m under the deck")
	check_eq([drop.landing_lanes, drop.landing_start_s, drop.landing_end_s],
			[PackedInt32Array([1, 2, 3]), start + 84.0, start + 98.0],
			"the eligible landing surface: 14 m beyond the lip")
	check_eq(drop.problems(5), PackedStringArray(), "problems of the launch")
	# The lanes 0 and 4 follow the slope: the baseline beside the drop.
	check(not ramp.lanes.has(0) and not ramp.lanes.has(4), "the outer lanes are no part of it")
	for proxy: CollisionProxy in course().build_proxies():
		check(proxy.route_id != 0 or proxy.s_max < ramp.start_s
				or proxy.s_min > drop.landing_end_s,
				"the proxy %d keeps off the drop and its landing surface" % proxy.id)


func test_a_racer_takes_the_marked_drop_with_its_trick_and_its_perfect_landing() -> void:
	var drop: LaunchOpportunity = course().opportunity_set.launches[0]
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			var note: String = "%d ticks per second, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Launch.race_at(rate, speed, course(),
					drop.ramp.start_s - Launch.LEAD_M, 1)
			if not check_not_null(simulation, "%s: a race on the course" % note):
				continue
			var opened: LaunchState = Launch.step_to_take_off(simulation, 3 * rate)
			if not check(opened.is_open(), "%s: the racer takes off from the deck" % note):
				continue
			check_eq(opened.launch_id, DROP_TRICK, "%s: the launch of the drop" % note)
			var motion: MotionState = Launch.motion_now(simulation)
			check(motion.height > 0.9 * Table.DECK_M, "%s: it leaves the deck %s m up"
					% [note, motion.height])
			var windows: Dictionary = Launch.windows(rate, opened.take_off_tick, drop, motion)
			var contact: int = windows["contact"]
			var run: Dictionary = Launch.fly(simulation, {
				int(windows["trick_first"]): InputFrame.JUMP_CONTEXT,
				contact - 1: InputFrame.JUMP_CONTEXT,
			})
			var events: Array[RaceEvent] = run["events"]
			var tricks: Array[RaceEvent] = Launch.tagged(events, RaceEvents.PERFECT_ACTION,
					&"trick")
			var landings: Array[RaceEvent] = Launch.tagged(events, RaceEvents.PERFECT_ACTION,
					&"perfect_landing")
			if check_eq([tricks.size(), landings.size()], [1, 1],
					"%s: one trick and one perfect landing" % note):
				check_eq([int(tricks[0].magnitude), int(landings[0].magnitude)],
						[DROP_TRICK, DROP_LANDING], "%s: their ids" % note)
				check_eq(landings[0].tick, contact, "%s: the landing in the computed tick" % note)
			check_eq(Launch.paid(simulation), TRICK_AND_LANDING_FLOW, "%s: the FLOW of both" % note)
			var landed_at: float = Launch.after_tick(run, "places", contact)
			check(landed_at >= drop.landing_start_s and landed_at <= drop.landing_end_s,
					"%s: it comes down on the landing surface, at %s m" % [note, landed_at])
			check_eq(Launch.after_tick(run, "speeds", contact), speed,
					"%s: a perfect landing keeps the speed" % note)
			check_eq(Kit.events_of(events, RaceEvents.HIT).size()
					+ Kit.events_of(events, RaceEvents.FELL).size()
					+ Kit.events_of(events, RaceEvents.LANDING_PENALTY).size(), 0,
					"%s: no hit, no fall, no landing penalty" % note)


func test_the_shortcut_of_f01_has_two_lanes_is_shorter_and_riskier_and_rejoins() -> void:
	var start: float = placement(&"F01").start_s[0]
	check_eq([start, placement(&"F01").route_ids], [510.0, PackedInt32Array([0, 2])],
			"F01 on the main route; its shortcut is route 2")
	var fork: RouteConnector = course().connectors[2]
	var merge: RouteConnector = course().connectors[3]
	check(fork.kind == RouteConnector.Kind.FORK and not fork.technical, "connector 2: a plain fork")
	check_eq([fork.from_route, fork.from_s, fork.to_route, fork.to_s], [0, start + 34.0, 2, 0.0],
			"it leaves the main route 34 m into F01")
	check_eq([fork.from_lanes, fork.to_lanes], [PackedInt32Array([0, 1]),
			PackedInt32Array([0, 1])], "the lanes 0 and 1 become the two lanes of the shortcut")
	check(merge.kind == RouteConnector.Kind.MERGE, "connector 3: the rejoin, a merge")
	check_eq([merge.from_route, merge.from_s, merge.to_route, merge.to_s],
			[2, 64.0, 0, start + 110.0], "the end of the shortcut rejoins the main route")
	check_eq([merge.from_lanes, merge.to_lanes], [PackedInt32Array([0, 1]),
			PackedInt32Array([0, 1])], "in the lanes that it left")
	check_eq(course().lane_count_on(2), 2, "lanes of the shortcut")
	# Shorter: 64 m against the 76 m of the main route between the fork and the merge.
	var shortcut: CourseRoute = course().routes[1]
	var detour: float = merge.to_s - fork.from_s
	check_eq([shortcut.length_m, detour], [Table.SHORTCUT_M, Table.DETOUR_M],
			"the shortcut and the stretch of the main route that it cuts")
	check(shortcut.length_m < detour, "the shortcut is shorter")
	# Riskier: two lanes, more hazard rows per metre, no lane that is free in every row, a gap.
	var blocked: Dictionary[int, bool] = {}
	var gaps: int = 0
	for cells: String in shortcut.row_cells:
		gaps += cells.count("G")
		for lane: int in cells.length():
			if cells[lane] != RaceCourse.FREE_CELL:
				blocked[lane] = true
	check_eq(shortcut.row_s.size(), 3, "hazard rows of the shortcut")
	check_eq(blocked.size(), 2, "every lane of the shortcut meets a hazard")
	check_eq(gaps, 1, "gaps of the shortcut")
	var main_rows: int = 0
	for s: float in course().row_s:
		main_rows += 1 if s > fork.from_s and s < merge.to_s else 0
	check(float(shortcut.row_s.size()) / shortcut.length_m > float(main_rows) / detour,
			"rows per metre: %d on %s m against %d on %s m" % [shortcut.row_s.size(),
			shortcut.length_m, main_rows, detour])
	# The preview of its fork. The shortcut is the straight chord on the level of the main route,
	# which swings out beside it and back: the two share ground at the fork and at the merge only.
	var preview: BranchPreview = Segments.course().previews[1]
	check_eq([preview.connector, preview.marker_s], [2, start + 2.0], "the preview of the fork")
	var graph: RouteGraph = RouteGraph.new(course())
	check_eq([graph.elevation(2, 0.0), graph.elevation(2, 32.0), graph.elevation(2, 64.0)],
			[0.0, 0.0, 0.0], "it stays on the level of the main route")
	for s: float in [fork.from_s, fork.from_s + 38.0, merge.to_s]:
		check_eq(graph.elevation(0, s), 0.0, "and so does the main route at %s m" % s)
	var chord: Vector3 = course().to_world(2, 32.0, 0.0, 0.0)
	var detour_middle: Vector3 = course().to_world(0, fork.from_s + 38.0, 0.0, 0.0)
	check(detour_middle.x - chord.x > 0.5 * float(course().lane_count + 2) * course().lane_width_m,
			"at its middle the main route lies %s m to the right of the shortcut: beside it"
			% (detour_middle.x - chord.x))
	check_eq([graph.mapped_progress(2, 0.0), graph.mapped_progress(2, 64.0)],
			[fork.from_s, merge.to_s], "the progress of its two ends on the main route")


func test_the_curve_of_u05_is_presentation_data_of_the_course() -> void:
	var knots: PackedFloat64Array = course().centerline_s
	var headings: PackedFloat64Array = course().centerline_heading_deg
	if not check(knots.size() == headings.size() and knots.size() >= 10,
			"knots of the centreline of the course: %d" % knots.size()):
		return
	for index: int in range(1, knots.size()):
		check(knots[index] > knots[index - 1], "the knot at %s m lies beyond the one before it"
				% knots[index])
	check_eq([knots[0], knots[knots.size() - 1]], [0.0, 700.0], "the knots span the main route")
	# U05, 60 to 150 m: 24 degrees to the right at its middle, and back.
	var start: float = placement(&"U05").start_s[0]
	check_eq([heading_at(start + 15.0), heading_at(start + 45.0), heading_at(start + 75.0)],
			[0.0, 24.0, 0.0], "the heading of the S-curve at its knots")
	check_near(heading_at(start + 30.0), 12.0, TOLERANCE, "linear between the knots")
	check_eq(heading_at(start + 90.0), 0.0, "U05 ends in the direction in which it starts")
	# The curve moves what follows it sideways: the entrance of U06 lies beside the start line.
	var after: Transform3D = placement(&"U06").entrance
	check(after.origin.x > 10.0 and after.origin.z > -150.0 and after.origin.z < -140.0,
			"the entrance of U06 in the world: %s" % after.origin)
	check(after.basis.is_equal_approx(Basis.IDENTITY), "it looks along the start direction again")
	check(placement(&"U05").entrance.is_equal_approx(Transform3D(Basis.IDENTITY,
			Vector3(0.0, 0.0, -60.0))), "U05 starts 60 m down the straight of S01")
	# F01 swings out and back, so that its shortcut is the chord.
	var turn: float = Table.detour_heading_deg()
	var fork_s: float = course().connectors[2].from_s
	check(turn > 30.0 and turn < 80.0, "the peak heading of the detour of F01: %s degrees" % turn)
	check_eq([heading_at(fork_s), heading_at(fork_s + 19.0), heading_at(fork_s + 38.0),
			heading_at(fork_s + 57.0), heading_at(fork_s + 76.0)], [0.0, turn, 0.0, -turn, 0.0],
			"the heading of the detour of F01 at its knots")
	var before: Vector3 = placement(&"F01").entrance.origin
	var behind: Vector3 = placement(&"F02").entrance.origin
	check_near(before.z - behind.z, 120.0 - (Table.DETOUR_M - Table.SHORTCUT_M), 0.001,
			"F01 is 12 m shorter in the world than along its main route")
	check_near(behind.x, before.x, 0.001, "and ends on the line on which it starts")
	# The two swings that take the main route off the elevated branch and back on to it: three
	# lanes to the left behind the fork of U06, three lanes to the right before the merge of R04.
	var swing: float = Table.swing_heading_deg()
	var split: float = course().connectors[0].from_s
	var join: float = course().connectors[1].to_s
	check(swing > 20.0 and swing < 40.0, "the peak heading of a swing: %s degrees" % swing)
	check_eq([heading_at(split), heading_at(split + 13.0), heading_at(split + 26.0)],
			[0.0, -swing, 0.0], "the swing of U06 behind its fork")
	check_eq([heading_at(join - 26.0), heading_at(join - 13.0), heading_at(join)],
			[0.0, swing, 0.0], "the swing of R04 before its merge")
	var shift: float = 3.0 * course().lane_width_m
	check_near(placement(&"R02").entrance.origin.x - after.origin.x, -shift, 0.001,
			"U06 ends three lanes to the left of its entrance")
	check_near(placement(&"F01").entrance.origin.x - placement(&"R04").entrance.origin.x, shift,
			0.001, "R04 ends three lanes to the right of its entrance")
	# The course has one world mapping, and the knots turn it: `centerline_transform`.
	check(course().centerline_transform(0, 105.0).basis.is_equal_approx(
			Basis(Vector3.UP, -deg_to_rad(24.0))),
			"the world mapping looks 24 degrees to the right at the middle of the S-curve")
	for entry: SegmentPlacement in Segments.course().placements:
		check(course().centerline_transform(0, entry.start_s[0]).is_equal_approx(entry.entrance),
				"the entrance of %s is the world mapping of the course at %s m"
				% [entry.segment_id, entry.start_s[0]])
	# Both sides of every connector are one place in the world: a branch starts where it leaves the
	# main route and ends where it joins it, lane for lane.
	for connector: RouteConnector in course().connectors:
		for index: int in connector.from_lanes.size():
			var from: Vector3 = course().to_world(connector.from_route, connector.from_s,
					course().lane_center_on(connector.from_route, connector.from_lanes[index]), 0.0)
			var to: Vector3 = course().to_world(connector.to_route, connector.to_s,
					course().lane_center_on(connector.to_route, connector.to_lanes[index]), 0.0)
			check(from.distance_to(to) < 0.001, ("the connector at %s m: lane %d of route %d and"
					+ " lane %d of route %d lie %s m apart") % [connector.from_s,
					connector.from_lanes[index], connector.from_route, connector.to_lanes[index],
					connector.to_route, from.distance_to(to)])
	# Behind its fork a branch runs on backwards in the lanes that it leaves: the follow camera of a
	# racer that has just taken the branch stands there, on the main route before the fork.
	var back: Vector3 = (course().to_world(1, -3.0, course().lane_center_on(1, 0), 0.0)
			- course().to_world(0, split - 3.0, course().lane_center_on(0, 2), 0.0))
	check(back.length() < 0.001, "3 m behind its fork the branch is the main route: %s m apart"
			% back.length())
	# Presentation data only: a course without the knots is the same course to the simulation.
	var straight: RaceCourse = course().duplicate() as RaceCourse
	straight.centerline_s = PackedFloat64Array()
	straight.centerline_heading_deg = PackedFloat64Array()
	check_eq(straight.problems(), PackedStringArray(), "a copy without the knots has no problem")
	var graph: RouteGraph = RouteGraph.new(course())
	var plain: RouteGraph = RouteGraph.new(straight)
	for route_id: int in course().route_count():
		check_eq([plain.length(route_id), plain.gates_of(route_id),
				plain.progress_knots_p(route_id)], [graph.length(route_id),
				graph.gates_of(route_id), graph.progress_knots_p(route_id)],
				"route %d: its length, its gates and its mapped progress without the knots"
				% route_id)


## The heading of the centreline of the main route of the course at `s`, in degrees.
func heading_at(s: float) -> float:
	return CourseRoute.profile_at(course().centerline_s, course().centerline_heading_deg, s)


func test_every_active_route_has_a_gate_at_every_stage_boundary() -> void:
	var graph: RouteGraph = RouteGraph.new(course())
	check_eq(graph.problems(), PackedStringArray(), "problems of the route graph")
	check_eq(graph.stage_count(), 4, "stage boundaries: three checkpoints and the finish gate")
	var none: float = RouteGraph.NO_GATE
	check_eq(graph.gates_of(0), PackedFloat64Array([138.0, 365.0, 580.0, 680.0]),
			"the gates of the main route: U05, R03, F01 and the finish gate of F02")
	# The gate inside the elevated branch: gate 1, 45 m into the elevated piece of R03.
	var inside: float = placement(&"R03").course_s(1, 45.0)
	check_near(inside, 14.0 + Table.swing_forward_m() + 90.0 + 45.0, TOLERANCE,
			"the gate of R03 on route 1: behind the piece of U06 and the 90 m of R02")
	check_eq(graph.gates_of(1), PackedFloat64Array([none, inside, none, none]),
			"the gate of the elevated branch: the one of R03")
	check_eq(graph.gates_of(2), PackedFloat64Array([none, none, 24.0, none]),
			"the gate of the shortcut: the one of F01")
	# Which route is active at which boundary, by the connectors alone: a branch is active at a
	# gate that lies between the point of its fork and the point of its merge on the main route.
	var active_gates: int = 0
	for route_id: int in range(1, course().route_count()):
		var from: float = -1.0
		var to: float = -1.0
		for connector: RouteConnector in course().connectors:
			if connector.kind == RouteConnector.Kind.FORK and connector.to_route == route_id:
				from = connector.from_s
			elif connector.from_route == route_id:
				to = connector.to_s
		for stage: int in graph.stage_count():
			var gate: float = course().gate_s(stage)
			var active: bool = from < gate and gate < to
			active_gates += 1 if active else 0
			check_eq(graph.gate_on(route_id, stage) != none, active,
					"route %d, active from %s m to %s m, and the gate at %s m"
					% [route_id, from, to, gate])
	check_eq(active_gates, 2, "boundaries that lie on a branch")
	# That gate on both routes: one stage boundary, one mapped progress, although the branch is
	# shorter than the main route beside it.
	check_eq(inside, graph.gate_on(1, 1), "the gate of R03 on route 1")
	check_eq(placement(&"R03").course_s(0, 45.0), graph.gate_on(0, 1), "and on the main route")
	check_eq(graph.mapped_progress(1, inside), 365.0, "both have the same mapped progress")
	check_eq([graph.entry_stage(1), graph.stage_at(1, inside - 0.1), graph.stage_at(1, inside)],
			[1, 1, 2], "the stage on the elevated branch before and behind its gate")
	check_eq([graph.entry_stage(2), graph.stage_at(2, 23.9), graph.stage_at(2, 24.0)], [2, 2, 3],
			"the stage on the shortcut before and behind its gate")
	# The finish gate spans the one route that reaches it: every branch has merged before it.
	for route_id: int in range(1, course().route_count()):
		check(graph.mapped_progress(route_id, graph.length(route_id)) < course().finish_s,
				"route %d rejoins before the finish gate" % route_id)
	# Every connector joins two positions of one stage (plan C2).
	for connector: RouteConnector in course().connectors:
		check_eq(graph.stage_at(connector.from_route, connector.from_s - 0.001),
				graph.stage_at(connector.to_route, maxf(connector.to_s - 0.001, 0.0)),
				"the stage on both sides of the connector at %s m" % connector.from_s)


func test_every_route_has_recovery_anchors() -> void:
	var counts: Dictionary[int, int] = {}
	for anchor: RecoveryAnchor in course().anchors:
		counts[anchor.route_id] = counts.get(anchor.route_id, 0) + 1
	check_eq(course().anchors.size(), 20, "recovery anchors of the course")
	check_eq([counts.get(0, 0), counts.get(1, 0), counts.get(2, 0)], [13, 5, 2],
			"anchors of the main route, of the elevated branch and of the shortcut")
	# Every piece of a route in every segment has an anchor of its own.
	for entry: SegmentPlacement in Segments.course().placements:
		var definition: TrackSegmentDefinition = Segments.registry().find(entry.segment_id)
		for track: int in definition.tracks.size():
			var found: int = 0
			for anchor: RecoveryAnchor in course().anchors:
				if (anchor.route_id == entry.route_ids[track] and anchor.s >= entry.start_s[track]
						and anchor.s < entry.start_s[track] + definition.tracks[track].length_m):
					found += 1
			check(found >= 1, "the piece of route %d in %s has %d anchors"
					% [entry.route_ids[track], entry.segment_id, found])
	# On every route an anchor stands before the first hazard, and every stage of a route has an
	# anchor that a racer of that stage may be placed at.
	var graph: RouteGraph = RouteGraph.new(course())
	var first_hazard: Dictionary[int, float] = {}
	for proxy: CollisionProxy in course().build_proxies():
		first_hazard[proxy.route_id] = minf(first_hazard.get(proxy.route_id, INF), proxy.s_min)
	for route_id: int in course().route_count():
		var first_anchor: float = INF
		for anchor: RecoveryAnchor in course().anchors:
			if anchor.route_id == route_id:
				first_anchor = minf(first_anchor, anchor.s)
		check(first_anchor < float(first_hazard[route_id]),
				"route %d: the first anchor at %s m, the first hazard at %s m"
				% [route_id, first_anchor, first_hazard[route_id]])
		for stage: int in graph.stage_count():
			if graph.gate_on(route_id, stage) == RouteGraph.NO_GATE:
				continue
			var from: float = 0.0
			if stage > graph.entry_stage(route_id):
				from = graph.gate_on(route_id, stage - 1)
			var usable: int = 0
			for anchor: RecoveryAnchor in course().anchors:
				if (anchor.route_id == route_id and anchor.s >= from
						and graph.anchor_usable(anchor, stage)):
					usable += 1
			check(usable >= 1, "route %d, stage %d: %d anchors between its gates"
					% [route_id, stage, usable])
	# The two gaps of the course have their anchor behind them, on their own route.
	var gaps: PackedInt32Array = PackedInt32Array()
	for proxy: CollisionProxy in course().build_proxies():
		if not proxy.is_gap():
			continue
		gaps.append(proxy.route_id)
		var behind: float = -INF
		for anchor: RecoveryAnchor in course().anchors:
			if anchor.route_id == proxy.route_id and anchor.s <= proxy.s_min:
				behind = maxf(behind, anchor.s)
		check(behind > proxy.s_min - 20.0, "the gap %d at %s m has its anchor at %s m"
				% [proxy.id, proxy.s_min, behind])
	check_eq(gaps, PackedInt32Array([0, 2]), "gaps: one on the main route, one on the shortcut")


func test_the_standing_major_hazard_of_r04_is_a_major_hit_and_a_sideways_placement() -> void:
	var majors: Array[CollisionProxy] = []
	for proxy: CollisionProxy in course().build_proxies():
		if proxy.is_major():
			majors.append(proxy)
	if not check_eq(majors.size(), 1, "proxies of the course with the tag major"):
		return
	var major: CollisionProxy = majors[0]
	check_eq(major.id, placement(&"R04").proxy_id(0, 0, 2), "it is the cell 'M' of R04, lane 2")
	check_eq(major.tags, [CollisionProxy.TAG_BLOCKS, CollisionProxy.TAG_MAJOR] as Array[StringName],
			"a full blocker whose hit is a major one")
	check_null(major.schedule, "it has no schedule: it stands where it was authored (KI-050)")
	check_eq([major.route_id, major.s_min, major.s_max], [0, 469.5, 470.5],
			"it stands on the terrace of R04, 60 m into the segment, behind the merge")
	check(major.s_min > course().connectors[1].to_s + 12.0,
			"the approach of its dodge starts behind the merge at %s m"
			% course().connectors[1].to_s)
	check_eq([major.lateral_min, major.lateral_max], [-1.0, 1.0], "in the middle lane")
	check_eq(course().row_cells[placement(&"R04").first_rows[0]], "..M..",
			"the lanes beside it are free")
	var shape: CollisionProxy = load(Table.MAJOR_SHAPE_PATH) as CollisionProxy
	check(shape.is_major() and shape.schedule == null and shape.id == Table.MAJOR_SHAPE_ID,
			"the shape of the key 'M' under resources/maps/shapes")
	# A racer that runs into it: one major hit, and after the crash it stands beside the hazard.
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			var note: String = "%d ticks per second, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Launch.race_at(rate, speed, course(),
					major.s_min - 10.0, 2)
			if not check_not_null(simulation, "%s: a race on the course" % note):
				continue
			var probe: RacerState = RacerState.new()
			var events: Array[RaceEvent] = []
			var crashed_at: float = -1.0
			var stood_up: bool = false
			for tick: int in 8 * rate:
				var stepped: Array[RaceEvent] = Kit.step_idle(simulation, 1)
				events.append_array(stepped)
				simulation.copy_racer_to(0, probe)
				if not Kit.events_of(stepped, RaceEvents.HIT).is_empty() and crashed_at < 0.0:
					crashed_at = probe.motion.s
					check_eq([probe.motion.mode, probe.motion.recovery, probe.motion.lane_to],
							[MotionState.Mode.RECOVERING, MotionState.Recovery.MAJOR, 2],
							"%s: the racer lies in lane 2 after the crash" % note)
				if not Kit.events_of(stepped, RaceEvents.RECOVERED).is_empty():
					stood_up = true
					check_eq([probe.motion.lane_from, probe.motion.lane_to, probe.motion.lateral],
							[1, 1, course().lane_center(1)],
							"%s: it stands up in lane 1, beside the hazard" % note)
					check_eq(probe.motion.s, crashed_at, "%s: at the place of the crash" % note)
				if stood_up and probe.motion.s > major.s_max + 2.0:
					break
			var hits: Array[RaceEvent] = Kit.events_of(events, RaceEvents.HIT)
			var recoveries: Array[RaceEvent] = Kit.events_of(events, RaceEvents.RECOVERED)
			if check_eq([hits.size(), recoveries.size()], [1, 1],
					"%s: one hit and one recovery" % note):
				check_eq([int(hits[0].magnitude), hits[0].context_tags], [major.id,
						[RaceEvents.TAG_MAJOR, CollisionProxy.TAG_BLOCKS] as Array[StringName]],
						"%s: the hit is a major one, of the standing blocker" % note)
				check_eq([int(recoveries[0].magnitude), recoveries[0].context_tags], [major.id,
						[RaceEvents.TAG_MAJOR] as Array[StringName]], "%s: the recovery" % note)
			check(crashed_at > major.s_min - 2.0 and crashed_at < major.s_min,
					"%s: the crash in front of the hazard, at %s m" % [note, crashed_at])
			check(probe.motion.s > major.s_max and probe.motion.lane_to == 1,
					"%s: the racer runs on past the hazard in lane 1, at %s m"
					% [note, probe.motion.s])
			check_eq(Kit.events_of(events, RaceEvents.FELL).size(), 0, "%s: no fall" % note)


func test_the_skill_opportunities_have_stable_ids() -> void:
	var opportunities: Array[SkillOpportunity] = course().opportunity_set.opportunities
	check_eq(opportunities.size(), 33, "skill opportunities of the course")
	var proxies: Dictionary[int, CollisionProxy] = {}
	for proxy: CollisionProxy in course().build_proxies():
		proxies[proxy.id] = proxy
	var seen: Dictionary[int, bool] = {}
	var slides: int = 0
	var dodges: int = 0
	# Per segment position: the opportunities whose id lies in the thousand of that position.
	var per_position: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0])
	for opportunity: SkillOpportunity in opportunities:
		check(not seen.has(opportunity.id), "the id %d stands once" % opportunity.id)
		seen[opportunity.id] = true
		slides += 1 if opportunity.action == SkillOpportunity.Action.SLIDE else 0
		dodges += 1 if opportunity.action == SkillOpportunity.Action.DODGE else 0
		var position: int = opportunity.id / TrackAssembler.ID_STEP - 1
		var local_id: int = opportunity.id % TrackAssembler.ID_STEP
		if not check(position >= 0 and position < 8, "the id %d names a segment" % opportunity.id):
			continue
		per_position[position] += 1
		var entry: SegmentPlacement = Segments.course().placements[position]
		# The local id is the local proxy id of the hazard: (row + 1) * 10 + lane.
		var proxy_id: int = entry.proxy_id(0, local_id / RaceCourse.ROW_ID_STEP - 1,
				local_id % RaceCourse.ROW_ID_STEP)
		check_eq(opportunity.proxy_ids, PackedInt32Array([proxy_id]),
				"the hazard of the opportunity %d" % opportunity.id)
		check_eq(opportunity.group_id, opportunity.id, "its reward group")
		var hazard: CollisionProxy = proxies.get(proxy_id)
		if not check_not_null(hazard, "the proxy %d of the opportunity %d" % [proxy_id,
				opportunity.id]):
			continue
		check(opportunity.approach_s < hazard.s_min and opportunity.clearance_s == hazard.s_max,
				"the opportunity %d spans its hazard" % opportunity.id)
		check(opportunity.approach_s >= entry.start_s[0], "it starts inside its segment, %s"
				% entry.segment_id)
		check_eq(hazard.has_tag(CollisionProxy.TAG_OVERHEAD),
				opportunity.action == SkillOpportunity.Action.SLIDE,
				"the action of the opportunity %d fits its hazard" % opportunity.id)
	check_eq([slides, dodges], [12, 21], "perfect slides and perfect dodges")
	check_eq(per_position, PackedInt32Array([2, 6, 4, 6, 3, 1, 6, 5]),
			"opportunities of S01, U05, U06, R02, R03, R04, F01 and F02")
	# The other opportunities of the course, each with its id: 40 ids in one name space.
	check_eq([course().connectors[0].transition_id, course().rails.size(),
			course().rail_transfers.size(), course().opportunity_set.launches.size()],
			[TRANSITION, 3, 1, 1], "the route transition, the rails, the transfer, the drop")
	# The Powerstep sequence of U05 in the course: three rows of two dodges, 1.5 s apart at 12 m/s.
	var rows: PackedFloat64Array = PackedFloat64Array()
	for opportunity: SkillOpportunity in opportunities:
		if opportunity.id / TrackAssembler.ID_STEP == 2 and not rows.has(opportunity.clearance_s):
			rows.append(opportunity.clearance_s)
	check_eq(rows, PackedFloat64Array([84.5, 102.5, 120.5]), "the rows of the sequence of U05")


func test_a_racer_runs_the_elevated_branch_from_the_fork_to_the_merge() -> void:
	# Lane 3 of the main route becomes lane 1 of the branch, which no hazard row of the branch
	# blocks: without an input the racer crosses the fork, the gate of the branch and the merge.
	# (The way on over the deck of the drop without a press is a run of
	# tests/track_generation/test_segment_safe_options.gd.)
	for cells: String in course().routes[0].row_cells:
		check_eq(cells[1], RaceCourse.FREE_CELL, "lane 1 of the branch is free in the row '%s'"
				% cells)
	var fork: RouteConnector = course().connectors[0]
	var merge: RouteConnector = course().connectors[1]
	for rate: int in Kit.RATES:
		var note: String = "%d ticks per second" % rate
		var simulation: RaceSimulation = Launch.race_at(rate, 18.0, course(), fork.from_s - 5.0, 3)
		if not check_not_null(simulation, "%s: a race on the course" % note):
			continue
		var probe: RacerState = RacerState.new()
		var events: Array[RaceEvent] = []
		var routes: PackedInt32Array = PackedInt32Array([0])
		var lanes: PackedInt32Array = PackedInt32Array([3])
		var progress: float = fork.from_s - 5.0
		var monotonic: bool = true
		for tick: int in 20 * rate:
			events.append_array(Kit.step_idle(simulation, 1))
			simulation.copy_racer_to(0, probe)
			monotonic = monotonic and probe.mapped_progress >= progress
			progress = probe.mapped_progress
			if probe.motion.route_id != routes[routes.size() - 1]:
				routes.append(probe.motion.route_id)
				lanes.append(probe.motion.lane_to)
			if probe.motion.route_id == 0 and probe.motion.s >= merge.to_s + 5.0:
				break
		check_eq(routes, PackedInt32Array([0, 1, 0]), "%s: main route, branch, main route" % note)
		check_eq(lanes, PackedInt32Array([3, 1, 3]), "%s: its lane on each of them" % note)
		check(monotonic, "%s: the mapped progress never falls" % note)
		var gates: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED)
		if check_eq(gates.size(), 1, "%s: one gate on the way, the one inside the branch" % note):
			check_eq(int(gates[0].magnitude), 2, "%s: checkpoint 2" % note)
		check_eq([probe.stage_index, probe.checkpoints_passed], [2, 2], "%s: its stage" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size()
				+ Kit.events_of(events, RaceEvents.FELL).size(), 0, "%s: no hit, no fall" % note)
		check(probe.motion.s >= merge.to_s + 5.0 and probe.motion.mode == MotionState.Mode.GROUNDED,
				"%s: it runs on the terrace of R04, at %s m" % [note, probe.motion.s])
		check_near(probe.mapped_progress, probe.motion.s, TOLERANCE,
				"%s: on the main route the progress is the position" % note)
