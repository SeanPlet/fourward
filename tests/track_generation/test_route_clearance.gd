extends "res://tests/harness/suite.gd"
## The clearance between the routes of a course (repair `03-segment-templates-fix1-1` of the review
## finding `branch-deck-intersects-main-lanes`; docs/TRACK_SEGMENT_GUIDE.md section 9;
## docs/TECHNICAL_PLAN.md TD-060): `RouteClearance.problems` reads the world mapping of a course and
## names every place where two routes lie in each other. The Phase 03 course and each template
## alone have no such place. The negative fixtures are small courses made by hand: the layout that
## the review found (a branch that climbs straight over the lanes that it forked from), the
## threshold of the room, a hazard on ground that two routes share, a branch that does not end
## where its merge joins the main route, and a template whose climb starts on shared ground,
## through the assembler.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := Segments.Table
const Kit := Segments.Kit

## The fixture: a main route of five lanes, and a branch of three lanes that leaves its lanes 2 to
## 4 at `FORK_S` and joins them again `BRANCH_M` further on.
const MAIN_M: float = 200.0
const FORK_S: float = 50.0
const BRANCH_M: float = 100.0
## The slab between a jump under a deck and the surface of the deck (TD-060).
const SLAB_M: float = 0.3
const ROOM: String = "they must be one surface or at least 3.6 m apart"


func headroom() -> float:
	return Segments.layout().headroom_m


## The fixture course with a branch of `length` metres whose surface follows the given knots.
func course_with(length: float, knots_s: Array[float], knots_m: Array[float]) -> RaceCourse:
	var course: RaceCourse = RaceCourse.new()
	course.course_id = &"clearance_fixture"
	course.lane_count = 5
	course.lane_width_m = Table.LANE_WIDTH_M
	course.route_length_m = MAIN_M
	course.finish_s = MAIN_M - 10.0
	course.shape_keys = Segments.layout().shape_keys
	course.shapes = Segments.layout().shapes
	var routes: Array[CourseRoute] = [CourseRoute.create(length, 3, PackedInt32Array(),
			PackedFloat64Array(), PackedFloat64Array(knots_s), PackedFloat64Array(knots_m))]
	course.routes = routes
	var connectors: Array[RouteConnector] = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, FORK_S, 1, 0.0,
				PackedInt32Array([2, 3, 4]), PackedInt32Array([0, 1, 2])),
		RouteConnector.create(RouteConnector.Kind.MERGE, 1, length, 0, FORK_S + BRANCH_M,
				PackedInt32Array([0, 1, 2]), PackedInt32Array([2, 3, 4])),
	]
	course.connectors = connectors
	return course


## The layout of the review: the branch climbs to `deck` over 4 to 16 m, straight over the lanes
## that it forked from, and comes down over 84 to 96 m.
func ramp_course(deck: float) -> RaceCourse:
	return course_with(BRANCH_M, [4.0, 16.0, 84.0, 96.0], [0.0, deck, deck, 0.0])


func found_on(course: RaceCourse) -> PackedStringArray:
	return RouteClearance.problems(course, headroom())


func test_the_course_and_every_template_alone_keep_their_room() -> void:
	check_eq(found_on(Segments.course().course), PackedStringArray(),
			"the routes of the Phase 03 course keep their room from each other")
	var with_branches: int = 0
	for id: StringName in Segments.registry().ids():
		var alone: RaceCourse = Segments.alone(id).course
		check_eq(found_on(alone), PackedStringArray(), "the routes of %s alone keep their room"
				% id)
		with_branches += 1 if alone.route_count() > 1 else 0
	check_eq(with_branches, 5, "templates whose course alone has a branch: U06, R02, R03, R04, F01")
	check_eq(RouteClearance.problems(null, headroom()), PackedStringArray(),
			"no course, no finding")
	check_eq(found_on(Segments.alone(&"S01").course), PackedStringArray(),
			"a course of one route has no other route to keep its room from")
	# The room: the apex of a jump, a standing racer and a slab; the deck of the elevated branch is
	# lower, which is why the branch lies beside the main route wherever it is up there.
	var movement: MovementConfig = Kit.load_movement()
	check_near(headroom(), movement.jump_apex_m + movement.standing_height_m + SLAB_M, 0.000001,
			"headroom_m of the layout: %s m apex, %s m standing, %s m slab"
			% [movement.jump_apex_m, movement.standing_height_m, SLAB_M])
	check(Table.DECK_M < headroom(), "the deck at %s m is lower than the room" % Table.DECK_M)
	var roomless: SegmentCourseLayout = Segments.layout().duplicate() as SegmentCourseLayout
	roomless.headroom_m = 0.0
	check_eq(roomless.problems(), PackedStringArray([
		"headroom_m must be a positive, finite number"]), "a layout without a room is refused")


func test_a_branch_that_climbs_over_the_lanes_it_forked_from_is_named() -> void:
	# The fixture itself, level: one surface from the fork to the merge.
	check_eq(found_on(course_with(BRANCH_M, [], [])), PackedStringArray(),
			"a level branch on the lanes of the main route is the surface of the main route")
	# The layout of the review: the ramp rises through the open lanes 2 to 4 of the main route,
	# and the deck 3.2 m above them is within reach of a jump.
	var named: String = ("surface clearance: route 1 from 5.0 m to 95.0 m lies on ground of route 0"
			+ " with as little as 0.27 m between the two surfaces: " + ROOM)
	check_eq(found_on(ramp_course(Table.DECK_M)), PackedStringArray([named]),
			"a branch that climbs to 3.2 m straight over the lanes that it forked from")
	# The same course on a main route that has turned 30 degrees before the fork: the branch runs
	# on in the direction of its fork, so the same place is named.
	var turned: RaceCourse = ramp_course(Table.DECK_M)
	turned.centerline_s = PackedFloat64Array([0.0, 40.0])
	turned.centerline_heading_deg = PackedFloat64Array([0.0, 30.0])
	check_eq(found_on(turned), PackedStringArray([named]), "the same on a main route that turned")
	var far: Vector3 = turned.to_world(1, BRANCH_M, 0.0, 0.0) - turned.to_world(1, 0.0, 0.0, 0.0)
	check_near(far.x, BRANCH_M * sin(deg_to_rad(30.0)), 0.001,
			"the branch of that course runs 30 degrees to the right in the world")
	# The threshold of the room: a surface 3.6 m above another is far enough, 3.59 m is not.
	check_eq(found_on(course_with(BRANCH_M, [0.0], [headroom()])), PackedStringArray(),
			"a branch that lies 3.6 m above the main route all the way")
	check_eq(found_on(course_with(BRANCH_M, [0.0], [headroom() - 0.01])), PackedStringArray([
		"surface clearance: route 1 from 0.0 m to 100.0 m lies on ground of route 0 with as little"
				+ " as 3.59 m between the two surfaces: " + ROOM]), "the same branch 1 cm lower")
	# A deck at the height of the room: its two ramps alone are named.
	check_eq(found_on(ramp_course(headroom())), PackedStringArray([
		"surface clearance: route 1 from 5.0 m to 95.0 m lies on ground of route 0 with as little"
				+ " as 0.30 m between the two surfaces: " + ROOM]),
			"a deck at 3.6 m over its ramps")
	# With another room the same course is another case: 3.2 m apart is enough for a room of 3.2 m
	# from 16 m to 84 m, so the ramps alone are left.
	check_eq(RouteClearance.problems(ramp_course(Table.DECK_M), Table.DECK_M).size(), 1,
			"the room is the one that the caller names")


func test_a_hazard_on_ground_that_two_routes_share_is_named() -> void:
	# A full blocker of the main route in lane 3, 10 m behind the fork, where the level branch is
	# the same ground: a racer of the branch would run through it.
	var apron: RaceCourse = course_with(BRANCH_M, [], [])
	apron.row_s = PackedFloat64Array([FORK_S + 10.0])
	apron.row_cells = PackedStringArray(["...B."])
	var blocker: CollisionProxy = apron.build_proxies()[0]
	check_eq([blocker.id, blocker.route_id], [apron.proxy_id_on(0, 0, 3), 0], "the blocker")
	check_eq(found_on(apron), PackedStringArray([proxy_reason(blocker, 0, 1)]),
			"a blocker of the main route on the ground of the branch")
	# A gap of the main route there is a hole in the ground of the branch.
	apron.row_cells = PackedStringArray(["...G."])
	var gap: CollisionProxy = apron.build_proxies()[0]
	check(gap.is_gap(), "the cell 'G' is a gap")
	check_eq(found_on(apron), PackedStringArray([proxy_reason(gap, 0, 1)]),
			"a gap of the main route in the ground of the branch")
	# A lane that the branch does not take is no ground of the branch.
	apron.row_cells = PackedStringArray(["B...."])
	check_eq(found_on(apron), PackedStringArray(), "a blocker in lane 0, beside the branch")
	# The hazards of the branch on the same ground are named the same way.
	var shared: RaceCourse = course_with(BRANCH_M, [], [])
	shared.routes[0].row_s = PackedFloat64Array([20.0])
	shared.routes[0].row_cells = PackedStringArray([".B."])
	var of_branch: CollisionProxy = shared.build_proxies()[0]
	check_eq(found_on(shared), PackedStringArray([proxy_reason(of_branch, 1, 0)]),
			"a blocker of the branch on the ground of the main route")
	# Under and on a branch that lies a room above the main route, both stand free.
	var bridge: RaceCourse = course_with(BRANCH_M, [0.0], [headroom()])
	bridge.row_s = PackedFloat64Array([FORK_S + 10.0, FORK_S + 30.0])
	bridge.row_cells = PackedStringArray(["...B.", "...G."])
	bridge.routes[0].row_s = PackedFloat64Array([20.0])
	bridge.routes[0].row_cells = PackedStringArray([".B."])
	check_eq(bridge.build_proxies().size(), 3, "two hazards under the bridge and one on it")
	check_eq(found_on(bridge), PackedStringArray(), "hazards a room apart from the other route")
	# The layout of the review: the blocker under the ramp reaches through its surface.
	var ramp: RaceCourse = ramp_course(Table.DECK_M)
	ramp.row_s = PackedFloat64Array([FORK_S + 10.0])
	ramp.row_cells = PackedStringArray(["...B."])
	var found: PackedStringArray = found_on(ramp)
	if check_eq(found.size(), 2, "the ramp and the blocker under it: %s" % found):
		check_contains(found[0], "surface clearance: route 1 from 5.0 m to 95.0 m", "the ramp")
		check_eq(found[1], proxy_reason(ramp.build_proxies()[0], 0, 1), "the blocker under it")


## The reason that names `proxy` of the route `own` on the ground of the route `other` of the
## fixture: where its reach starts, counted along the other route.
func proxy_reason(proxy: CollisionProxy, own: int, other: int) -> String:
	var at: float = RaceCourse.reach_start(proxy) + (FORK_S if own == 1 else -FORK_S)
	return ("proxy clearance: proxy %d of route %d stands on ground of route %d, at %.1f m of it,"
			+ " inside its room: from its surface to 3.6 m above it") % [proxy.id, own, other, at]


func test_a_branch_that_does_not_end_where_it_joins_is_named() -> void:
	# One metre too long: its end lies 1 m beyond the place on the main route that its merge joins.
	check_eq(found_on(course_with(BRANCH_M + 1.0, [], [])), PackedStringArray([
		"route closure: connector 1 joins lanes that lie 1.00 m apart in the world: route 1 at"
				+ " 101.0 m and route 0 at 150.0 m"]), "a branch that is 1 m too long")
	# Turned at its end: the lanes that the merge joins do not run in one direction.
	var turned: RaceCourse = course_with(BRANCH_M, [], [])
	turned.routes[0].centerline_s = PackedFloat64Array([90.0, 100.0])
	turned.routes[0].centerline_heading_deg = PackedFloat64Array([0.0, 5.0])
	var found: PackedStringArray = found_on(turned)
	if check_eq(found.size(), 2, "a branch that ends 5 degrees off: %s" % found):
		check_contains(found[0], "route closure: connector 1 joins lanes that lie 0.", "its place")
		check_eq(found[1], "route closure: connector 1 joins routes that run 5.00 degrees apart"
				+ " there: route 1 at 100.0 m and route 0 at 150.0 m", "its direction")
	# The fork of a branch is closed by the world mapping itself; the merge is the test.
	var mapped: Vector3 = (turned.to_world(1, 0.0, turned.lane_center_on(1, 0), 0.0)
			- turned.to_world(0, FORK_S, turned.lane_center_on(0, 2), 0.0))
	check(mapped.length() < 0.001, "lane 0 of the branch starts in lane 2 of the main route")


func test_a_template_whose_climb_starts_on_shared_ground_is_refused_by_the_assembler() -> void:
	var registry: SegmentRegistry = Segments.registry()
	var source: TrackSegmentDefinition = registry.find(&"U06")
	check_eq(source.tracks[1].elevation_s, PackedFloat64Array([26.0, 38.0]),
			"the branch of U06 climbs behind the swing of the main route, from 26 m on")
	# The same template with the climb 12 m earlier: the ramp rises out of the ground that the
	# main route still crosses while it swings away.
	var early: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	early.tracks[1].elevation_s = PackedFloat64Array([14.0, 26.0])
	check_eq(early.problems(Table.LANE_WIDTH_M), PackedStringArray(),
			"the template itself has no problem: the rule is one of the course")
	var assembly: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(early))
	if not check(assembly.course != null and not assembly.is_valid(),
			"the course is handed out and is not valid: %s" % assembly.problems):
		return
	check_eq(assembly.course.problems(), PackedStringArray(),
			"the course validation has no reason against it: the simulation keeps the routes apart")
	if not check_eq(assembly.problems.size(), 1, "its one problem: %s" % assembly.problems):
		return
	# "course: surface clearance: route 1 from <first> m to <last> m lies on ground of route 0 with
	# as little as <least> m between the two surfaces: ...". The places are those of the edges of
	# both strips in the swing, so they are no round numbers.
	var reason: String = assembly.problems[0]
	var words: PackedStringArray = reason.split(" ")
	if check(reason.begins_with("course: surface clearance: route 1 from ")
			and reason.contains(" m lies on ground of route 0 with as little as ")
			and reason.ends_with(ROOM) and words.size() > 22, "the reason: %s" % reason):
		var first: float = words[6].to_float()
		var last: float = words[9].to_float()
		var least: float = words[21].to_float()
		check(first >= 14.0 and first <= 15.0, "it starts where the climb starts, at 14 m: %s m"
				% first)
		# The shared ground ends where the swing of the main route has left the lanes of the branch.
		check(last > 22.0 and last < Table.swing_forward_m(),
				"the last place that is named, %s m, lies inside the swing of %s m" % [last,
				Table.swing_forward_m()])
		check(least > 0.0 and least < 0.3, "the least distance of the two surfaces: %s m" % least)
	# And alone, between its generated lead-in and finish.
	var alone: CourseAssembly = TrackAssembler.assemble_alone(&"U06", Segments.layout(),
			Segments.registry_with(early))
	check(alone.course != null and alone.problems.size() == 1
			and alone.problems[0].begins_with("course: surface clearance: route 1 from 14."),
			"the same template alone: %s" % alone.problems)
