extends "res://tests/harness/suite.gd"
## What `RaceCourse.problems()` accepts and refuses of a course with routes (task 03-route-graph;
## docs/plans/PHASE_03.md sections 4.2 and 4.5; docs/TECHNICAL_PLAN.md TD-057): the fixture course
## of tests/race/route_kit.gd has no problem and its graph holds the values of the kit's tables;
## one negative fixture for each named reason of the task (a connector into another stage, a gate
## missing on an active route, overlapping connectors, a lane map out of range, an anchor beyond a
## gate, an elevation step without a connector), each a copy of the fixture with one value changed;
## more defects with their reasons; a branch of a branch; a course of one route, which has no
## graph at all; and the tick rate below which `RaceSetup.problems()` refuses a course with
## branches, because one tick would move a racer further than its connectors are kept clear.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

## Defects beside the six named ones: the name of the change of `broken` and a part of the reason.
const MORE_DEFECTS: Dictionary[String, String] = {
	"drop_ends_level": "a drop must end above the route that it drops to",
	"six_lanes": "route 1 must have 2 to 5 lanes",
	"one_lane": "route 1 must have 2 to 5 lanes",
	"no_anchor": "route 3 has no recovery anchor",
	"proxy_at_a_connector": "lies less than 1.0 m from connector 0",
	"gate_at_a_connector": "gate 0 of route 1 lies less than 1.0 m from a connector end",
	"no_way_out": "route 3 must have exactly one merge or drop out of it",
	"two_forks": "route 1 must have exactly one fork into it",
	"fork_into_the_middle": "connector 0 must fork on to the start of route 1",
	"merge_from_the_middle": "connector 1 must leave route 1 at its end",
	"gates_out_of_order": "the mapped progress of route 2 must rise along it",
	"unknown_gate": "route 1 names gate 7, which the course does not have once",
	"anchor_off_the_route": "anchor 6 must lie on route 1",
	"anchor_on_no_route": "anchor 6 names route 9, which the course does not have",
	"short_route": "route 3 must be at least 2.0 m long",
	"partial_merge": "a merge or a drop must map every lane of route 1",
	"missing_route": "route 2 is missing",
	"missing_connector": "connector 2 is missing",
}
## A part of the reason with which `RaceSetup.problems()` refuses a tick rate at which one tick
## moves a racer further than the connectors of a course with branches are kept clear.
const CLEARANCE_REASON: String = "keeps clear at its connectors"


func test_the_fixture_course_has_no_problem_and_its_graph_holds_the_tables() -> void:
	var course: RaceCourse = Routes.build()
	check_eq(course.problems(), PackedStringArray(), "problems of the fixture course")
	check(course.has_route_graph(), "the fixture has a route graph")
	check_eq(course.route_count(), Routes.ROUTE_COUNT, "routes of the fixture")
	var graph: RouteGraph = RouteGraph.new(course)
	check_eq(graph.problems(), PackedStringArray(), "problems of the graph")
	check_eq(graph.stage_count(), Routes.STAGES, "stages")
	for route: int in Routes.ROUTE_COUNT:
		check_eq(graph.lane_count(route), Routes.LANES[route], "lanes of route %d" % route)
		check_eq(course.lane_count_on(route), Routes.LANES[route], "lanes by the course")
		check_eq(graph.length(route), Routes.LENGTHS[route], "length of route %d" % route)
		check_eq(graph.entry_stage(route), Routes.ENTRY_STAGES[route],
				"the stage in which a racer enters route %d" % route)
		for stage: int in Routes.STAGES:
			check_eq(graph.gate_on(route, stage), Routes.gate_on(route, stage),
					"gate %d on route %d" % [stage, route])
		for lane: int in Routes.LANES[route]:
			check_eq(course.lane_center_on(route, lane), Routes.lane_center(route, lane),
					"centre of lane %d of route %d" % [lane, route])
	var network: RouteNetwork = course.build_route_network()
	if check_not_null(network, "the network of the movement"):
		check_eq(network.route_count(), Routes.ROUTE_COUNT, "routes of the network")
		for index: int in Routes.CONNECTOR_COUNT:
			check_eq(network.drop_height_at(index),
					Routes.DROP_HEIGHT_M if index == Routes.DROP_2 else 0.0,
					"height of connector %d" % index)
		check_eq(network.end_s(0), INF, "the main route has no end that a connector leaves")
		for route: int in range(1, Routes.ROUTE_COUNT):
			check_eq(network.end_s(route), Routes.LENGTHS[route], "end of route %d" % route)
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var race_setup: RaceSetup = Routes.make_setup(rate, speed,
					PackedInt32Array([0, 1, 2, 3]))
			check_eq(race_setup.problems(), PackedStringArray(),
					"problems of a race at %d ticks per second and %s m/s" % [rate, speed])
			check_not_null(Kit.make_race(race_setup), "the race is set up")


func test_a_course_of_one_route_has_no_graph_and_no_network() -> void:
	var course: RaceCourse = Kit.load_course()
	check(not course.has_route_graph(), "the greybox course has no route graph")
	check_eq(course.route_count(), 1, "routes of the greybox course")
	check_null(course.build_route_network(), "its movement has no network")
	check_null(RaceProgressTracker.new(course).get_graph(), "its tracker has no graph")
	check_eq(course.lane_count_on(0), course.lane_count, "lanes of route 0")
	check_eq(course.lane_count_on(1), 0, "lanes of a route that it does not have")
	check_eq(course.proxy_id_on(0, 3, 2), course.proxy_id(3, 2), "proxy ids of route 0")
	# Every defect of this suite is one of the routes: a course without them keeps its checks.
	check_eq(course.problems(), PackedStringArray(), "problems of the greybox course")


func test_a_connector_into_another_stage_is_refused() -> void:
	# Route 1 has gate 0, so its end lies in stage 1. Joined to the main route before gate 0, it
	# would put a racer that passed the checkpoint back into stage 0, in front of the same gate.
	var merged_early: RaceCourse = Routes.build()
	merged_early.connectors[Routes.MERGE_1].to_s = 60.0
	check_refused(merged_early, "connector 1 leads into another stage", "a merge before gate 0")
	var dropped_early: RaceCourse = Routes.build()
	dropped_early.connectors[Routes.DROP_2].to_s = 118.0
	check_refused(dropped_early, "connector 3 leads into another stage", "a drop before gate 1")
	# A route without the gate that joins the main route beyond it skips the gate.
	var skipping: RaceCourse = Routes.build()
	skipping.routes[1].gate_stages = PackedInt32Array()
	skipping.routes[1].gate_s = PackedFloat64Array()
	check_refused(skipping, "connector 3 leads into another stage", "a drop beyond a skipped gate")


func test_a_gate_missing_on_an_active_route_is_refused() -> void:
	var course: RaceCourse = Routes.build()
	course.routes[0].gate_stages = PackedInt32Array()
	course.routes[0].gate_s = PackedFloat64Array()
	check_refused(course, "route 1 is active at gate 0 but has no position for it: a gate missing"
			+ " on an active route", "route 1 without gate 0")
	# The finish gate spans every route that reaches it (C5).
	var unfinished: RaceCourse = Routes.build()
	unfinished.routes[2].gate_stages = PackedInt32Array()
	unfinished.routes[2].gate_s = PackedFloat64Array()
	check_refused(unfinished, "route 3 is active at gate 2 but has no position for it: a gate"
			+ " missing on an active route", "route 3 without the finish gate")


func test_overlapping_connectors_are_refused() -> void:
	# The fork of route 2 half a metre beyond the place where route 1 joins the main route.
	var course: RaceCourse = Routes.build()
	course.connectors[Routes.FORK_2].from_s = 70.5
	check_refused(course, "connectors 1 and 2 are overlapping connectors on route 0",
			"a fork at a merge")
	# Two forks at one place.
	var twice: RaceCourse = Routes.build()
	twice.connectors[Routes.FORK_2].from_s = 24.0
	check_refused(twice, "connectors 0 and 2 are overlapping connectors on route 0",
			"two forks at one place")


func test_a_lane_map_out_of_range_is_refused() -> void:
	var course: RaceCourse = Routes.build()
	course.connectors[Routes.FORK_1].from_lanes = PackedInt32Array([4, 5])
	check_refused(course, "connector 0: the lane map is out of range: lane 5 of route 0 does not"
			+ " exist", "a fork from a lane that the main route does not have")
	var target: RaceCourse = Routes.build()
	target.connectors[Routes.MERGE_1].to_lanes = PackedInt32Array([4, 5])
	check_refused(target, "connector 1: the lane map is out of range: lane 5 of route 0 does not"
			+ " exist", "a merge on to a lane that the main route does not have")
	var branch: RaceCourse = Routes.build()
	branch.connectors[Routes.FORK_1].to_lanes = PackedInt32Array([1, 2])
	check_refused(branch, "connector 0: the lane map is out of range: lane 2 of route 1 does not"
			+ " exist", "a fork on to a lane that the branch does not have")


func test_an_anchor_beyond_a_gate_is_refused() -> void:
	# Route 3 has the finish gate at 18 m: no racer of any stage may be put beyond it.
	var course: RaceCourse = Routes.build()
	course.anchors.append(RecoveryAnchor.create(3, 22.0, 0))
	check_refused(course, "anchor 6 lies at or beyond the finish gate of route 3: an anchor beyond"
			+ " a gate", "an anchor beyond the finish gate of a branch")
	var on_the_gate: RaceCourse = Routes.build()
	on_the_gate.anchors.append(RecoveryAnchor.create(3, 18.0, 0))
	check_refused(on_the_gate, "an anchor beyond a gate", "an anchor on the finish gate")
	var before: RaceCourse = Routes.build()
	before.anchors.append(RecoveryAnchor.create(3, 16.0, 1))
	check_eq(before.problems(), PackedStringArray(), "an anchor before the finish gate is taken")


func test_an_elevation_step_without_a_connector_is_refused() -> void:
	# A profile that jumps by half a metre at one place.
	var stepped: RaceCourse = Routes.build()
	stepped.elevation_s = PackedFloat64Array([0.0, 100.0, 100.0])
	check_refused(stepped, "route 0 has an elevation step without a connector at 100.0 m",
			"a step in the profile of the main route")
	var branch: RaceCourse = Routes.build()
	branch.routes[1].elevation_s = PackedFloat64Array([0.0, 20.0, 20.0])
	branch.routes[1].elevation_m = PackedFloat64Array([0.0, 0.0, 3.0])
	check_refused(branch, "route 2 has an elevation step without a connector at 20.0 m",
			"a step in the profile of a branch")
	# A fork and a merge join surfaces of one height: route 1 raised by a metre has a step at both.
	var raised: RaceCourse = Routes.build()
	raised.routes[0].elevation_s = PackedFloat64Array([0.0])
	raised.routes[0].elevation_m = PackedFloat64Array([1.0])
	check_refused(raised, "connector 0 joins surfaces -1.0 m apart in height: an elevation step"
			+ " without a connector that drops", "a fork on to a raised branch")
	check_refused(raised, "connector 1 joins surfaces 1.0 m apart in height: an elevation step"
			+ " without a connector that drops", "a merge from a raised branch")
	# The end of route 2 lies 2.5 m above the main route: only a drop may join them.
	var merged: RaceCourse = Routes.build()
	merged.connectors[Routes.DROP_2].kind = RouteConnector.Kind.MERGE
	check_refused(merged, "connector 3 joins surfaces 2.5 m apart in height: an elevation step"
			+ " without a connector that drops", "a merge where the route ends above the other")


func test_more_defects_of_the_routes_are_refused_with_their_reasons() -> void:
	for defect: String in MORE_DEFECTS:
		check_refused(broken(defect), MORE_DEFECTS[defect], defect)


func test_a_branch_of_a_branch_maps_its_progress_through_its_parent() -> void:
	# Route 4 forks from lane 1 of route 1 at 12 m and merges back on to both of its lanes at 24 m.
	var course: RaceCourse = Routes.build()
	course.routes.append(CourseRoute.create(10.0, 2, PackedInt32Array(), PackedFloat64Array()))
	course.connectors.append(RouteConnector.create(RouteConnector.Kind.FORK, 1, 12.0, 4, 0.0,
			PackedInt32Array([1]), PackedInt32Array([0])))
	course.connectors.append(RouteConnector.create(RouteConnector.Kind.MERGE, 4, 10.0, 1, 24.0,
			PackedInt32Array([0, 1]), PackedInt32Array([0, 1])))
	course.anchors.append(RecoveryAnchor.create(4, 2.0, 0))
	check_eq(course.problems(), PackedStringArray(), "problems of the course")
	var graph: RouteGraph = RouteGraph.new(course)
	check_eq(graph.entry_stage(4), 0, "route 4 starts in the stage of its fork")
	check_near(graph.mapped_progress(4, 0.0), Routes.reference_progress(1, 12.0),
			Routes.TOLERANCE, "the progress at its fork")
	check_near(graph.mapped_progress(4, 10.0), Routes.reference_progress(1, 24.0),
			Routes.TOLERANCE, "the progress at its merge")
	var previous: float = graph.mapped_progress(4, 0.0)
	for step: int in range(1, 21):
		var progress: float = graph.mapped_progress(4, 0.5 * float(step))
		check(progress > previous, "the progress rises at %s m of route 4" % (0.5 * float(step)))
		previous = progress
	# Its fork takes lane 1 alone, and a racer that comes into lane 0 of it keeps its place.
	var network: RouteNetwork = graph.build_network()
	check_eq(network.crossed(1, 11.9, 12.1, 1), 6, "lane 1 of route 1 takes the fork")
	check_eq(network.crossed(1, 11.9, 12.1, 0), RouteNetwork.NONE, "lane 0 stays on route 1")
	check_eq(network.lateral_shift_at(6), Routes.lane_center(1, 0) - Routes.lane_center(1, 1),
			"lane 1 of two becomes lane 0 of two")


func test_a_tick_longer_than_the_clearance_of_the_connectors_is_refused_at_set_up() -> void:
	# Gates, proxies, anchors and skill spans keep `CONNECTOR_CLEARANCE_M` from every connector
	# end, so that the tick that changes the route meets none of them. That holds while the
	# movement of one tick at the speed cap and half a racer fit into the clearance: the least
	# tick rate follows from the tunables, and both rates of the suites lie above it.
	var movement: MovementConfig = Kit.load_movement()
	var room: float = RouteGraph.CONNECTOR_CLEARANCE_M - 0.5 * movement.racer_length_m
	var least_rate: int = ceili(movement.speed_cap_mps / room)
	check(least_rate > 1 and least_rate < Kit.RATES[0],
			"the least tick rate of a course with branches, %d, lies below the rates of the suites"
			% least_rate)
	var slots: PackedInt32Array = PackedInt32Array([0])
	for speed: float in Routes.SPEEDS:
		var note: String = "%s m/s" % speed
		var coarse: RaceSetup = Routes.make_setup(least_rate - 1, speed, slots)
		var found: PackedStringArray = coarse.problems()
		if check_eq(found.size(), 1, "problems at %d ticks per second: %s, %s"
				% [least_rate - 1, found, note]):
			check(found[0].contains(CLEARANCE_REASON), "the reason names the clearance: %s, %s"
					% [found[0], note])
		var simulation: RaceSimulation = RaceSimulation.new()
		check_eq(simulation.setup(coarse), ERR_INVALID_PARAMETER, "no race is set up, %s" % note)
		var fine: RaceSetup = Routes.make_setup(least_rate, speed, slots)
		check_eq(fine.problems(), PackedStringArray(), "problems at %d ticks per second, %s"
				% [least_rate, note])
		check_not_null(Kit.make_race(fine), "a race is set up at that rate, %s" % note)
	# A course of one route has no connector: the rule asks nothing of it.
	var single: RaceSetup = Kit.make_setup(least_rate - 1, slots)
	check_eq(single.problems(), PackedStringArray(), "problems of the greybox course at %d ticks"
			% (least_rate - 1) + " per second")
	check_not_null(Kit.make_race(single), "a race on the greybox course is set up at that rate")


## Checks that the course has a problem that holds `reason`, and that no race is set up on it.
func check_refused(course: RaceCourse, reason: String, what: String) -> void:
	var found: PackedStringArray = course.problems()
	var named: bool = false
	for problem: String in found:
		named = named or problem.contains(reason)
	check(named, "%s: a problem with the reason '%s' among %s" % [what, reason, found])
	var race_setup: RaceSetup = Kit.make_setup(Kit.RATES[0], PackedInt32Array([0]))
	race_setup.course = course
	var simulation: RaceSimulation = RaceSimulation.new()
	check_eq(simulation.setup(race_setup), ERR_INVALID_PARAMETER, "%s: no race is set up" % what)


## A copy of the fixture course with the one defect of that name.
func broken(defect: String) -> RaceCourse:
	var course: RaceCourse = Routes.build()
	match defect:
		"drop_ends_level":
			course.routes[1].elevation_m = PackedFloat64Array([0.0, 0.5])
		"six_lanes":
			course.routes[0].lane_count = 6
		"one_lane":
			course.routes[0].lane_count = 1
		"no_anchor":
			course.anchors.remove_at(4)
		"proxy_at_a_connector":
			course.routes[0].row_s[0] = 0.9
		"gate_at_a_connector":
			course.routes[0].gate_s[0] = 49.5
		"no_way_out":
			course.connectors.remove_at(Routes.MERGE_3)
		"two_forks":
			course.connectors.append(RouteConnector.create(RouteConnector.Kind.FORK, 0, 30.0, 1,
					0.0, PackedInt32Array([3, 4]), PackedInt32Array([0, 1])))
		"fork_into_the_middle":
			course.connectors[Routes.FORK_1].to_s = 5.0
		"merge_from_the_middle":
			course.connectors[Routes.MERGE_1].from_s = 45.0
		"gates_out_of_order":
			course.routes[1].gate_stages = PackedInt32Array([1, 2])
			course.routes[1].gate_s = PackedFloat64Array([26.0, 30.0])
		"unknown_gate":
			course.routes[0].gate_stages = PackedInt32Array([0, 7])
			course.routes[0].gate_s = PackedFloat64Array([42.0, 45.0])
		"anchor_off_the_route":
			course.anchors.append(RecoveryAnchor.create(1, 50.0, 0))
		"anchor_on_no_route":
			course.anchors.append(RecoveryAnchor.create(9, 5.0, 0))
		"short_route":
			course.routes[2].length_m = 1.5
		"partial_merge":
			course.connectors[Routes.MERGE_1].from_lanes = PackedInt32Array([0])
			course.connectors[Routes.MERGE_1].to_lanes = PackedInt32Array([3])
		"missing_route":
			# An entry of the list without a route, as a course file with a lost sub-resource has.
			course.routes[1] = null
		"missing_connector":
			course.connectors[Routes.FORK_2] = null
	return course
